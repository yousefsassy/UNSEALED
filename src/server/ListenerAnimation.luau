--!strict
-- The Listener's animation presentation (M5 Phase 4B). Server-side only: the server creates the Animator under the
-- entity's Humanoid and plays the tracks, so every client sees the same clips (Animator replication).
-- Cosmetic only. It reads the brain and the root's velocity; it never changes gameplay state, timing or speed.
-- Damage stays with ListenerService.resolve; the AttackStrike "Strike" marker is decoration.
-- One base clip plays at a time (DormantIdle, Wake, Listen, PatrolWalk, InvestigateWalk, HuntRun, LostSearch, PostKill),
-- switched only when the wanted clip changes. AttackStrike plays over it from the telegraph; it stops (AttackCancelFade)
-- if the attack is withdrawn before the strike resolves, and after a resolved strike it is faded out as soon as the
-- body moves again. PostKill (3.0 s = PostKillPause) plays once after the Listener's own strike killed its target.
-- The clips are authored for the custom mesh rig only: a body without its Motor6Ds (the primitive fallback) gets none.
local ListenerAnimation = {}

local RIG_ROOT = "Listener_Pelvis" -- the custom rig's Root Motor6D lives in this part (assets/README.md, Rig assembly)

export type Rig = {
	tracks: { [string]: AnimationTrack },
	base: string?,
	moving: boolean,
	attackId: number?,
	struck: boolean,
	wakeDone: boolean,
	postKill: boolean,
}

-- Pure choice of the base clip. `moving` already has hysteresis applied (ListenerAnimation.Moving).
-- Lost moves at patrol speed, so it walks with PatrolWalk and scans with LostSearch while it stands.
function ListenerAnimation.Choose(state: string, waking: boolean, moving: boolean, postKill: boolean?): string
	if state == "Dormant" then
		return "DormantIdle"
	elseif waking then
		return "Wake"
	elseif moving then
		return if state == "Hunting"
			then "HuntRun"
			elseif state == "Investigating" then "InvestigateWalk"
			else "PatrolWalk"
	elseif postKill then
		return "PostKill"
	end
	return if state == "Lost" then "LostSearch" else "Listen"
end

-- Hysteresis on horizontal speed, so a waypoint turn or a brief slowdown does not flicker between clips.
function ListenerAnimation.Moving(wasMoving: boolean, speed: number, wantsToMove: boolean, config: any): boolean
	if not wantsToMove then
		return false
	end
	return if wasMoving then speed >= config.MoveStop else speed > config.MoveStart
end

-- Creates the Animator (server-owned) and loads every configured clip once. Returns nil without Animations, or when
-- the body is not the custom rig (the clips would have no joints to drive).
function ListenerAnimation.Attach(humanoid: Humanoid, config: any): Rig?
	if not config.Animations then
		return nil
	end
	local rigRoot = humanoid.Parent and humanoid.Parent:FindFirstChild(RIG_ROOT)
	if not (rigRoot and rigRoot:FindFirstChildOfClass("Motor6D")) then
		warn("[Listener] body has no custom rig: animations off")
		return nil
	end
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local tracks = {}
	for name, id in config.Animations do
		local animation = Instance.new("Animation")
		animation.Name = name
		animation.AnimationId = id
		tracks[name] = animator:LoadAnimation(animation)
	end
	return {
		tracks = tracks,
		base = nil,
		moving = false,
		attackId = nil,
		struck = false,
		wakeDone = false,
		postKill = false,
	}
end

-- The Listener's own strike killed its target (the brain starts PostKillPause).
function ListenerAnimation.Killed(rig: Rig)
	rig.postKill = true
end

-- The attack in flight resolved (hit or miss): let the swing finish instead of cancelling it.
function ListenerAnimation.Struck(rig: Rig, attackId: number)
	if rig.attackId == attackId then
		rig.struck = true
	end
end

local function setBase(rig: Rig, name: string, config: any)
	if rig.base == name then
		return
	end
	local old = rig.base and rig.tracks[rig.base :: string]
	if old then
		old:Stop(config.AnimationFade)
	end
	rig.base = name
	local track = rig.tracks[name]
	if track then
		track:Play(config.AnimationFade)
	end
end

-- Called every brain tick after navigation. `attack` is the brain's attack in flight (nil when none).
function ListenerAnimation.Update(
	rig: Rig,
	state: string,
	waking: boolean,
	attack: { id: number }?,
	wantsToMove: boolean,
	horizontalSpeed: number,
	walkSpeed: number,
	config: any
)
	rig.moving = ListenerAnimation.Moving(rig.moving, horizontalSpeed, wantsToMove, config)
	-- PostKill is a one-shot: it ends with its clip, or early if the pause ends first (moving, or a new state).
	local postKill = rig.tracks.PostKill
	if rig.moving or state ~= "Listening" or (rig.base == "PostKill" and postKill and not postKill.IsPlaying) then
		rig.postKill = false
	end
	local name = ListenerAnimation.Choose(state, waking, rig.moving, rig.postKill)
	-- Wake is a one-shot: once it has ended, hold Listen rather than the rest pose or a replay.
	local wake = rig.tracks.Wake
	if name == "Wake" and rig.base == "Wake" and wake and not wake.IsPlaying then
		rig.wakeDone = true
	end
	if name == "Wake" and rig.wakeDone then
		name = "Listen"
	end
	setBase(rig, name, config)
	local authored = config.AnimationAuthoredSpeed[name]
	local base = rig.tracks[name]
	if authored and base then
		local rate = walkSpeed / authored
		if math.abs(base.Speed - rate) > 0.01 then -- only when WalkSpeed changed: no per-tick rate jitter
			base:AdjustSpeed(rate)
		end
	end

	local strike = rig.tracks.AttackStrike
	if not strike then
		return
	end
	if attack and attack.id ~= rig.attackId then
		rig.attackId, rig.struck = attack.id, false
		strike:Play(config.AttackFade)
	elseif not attack and rig.attackId then
		if not rig.struck then
			strike:Stop(config.AttackCancelFade) -- withdrawn before the strike: never shows a completed swing
			rig.attackId = nil
		elseif rig.moving or not strike.IsPlaying then
			strike:Stop(config.AnimationFade)
			rig.attackId = nil
		end
	end
end

return ListenerAnimation
