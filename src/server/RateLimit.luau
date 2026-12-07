--!strict
-- Token bucket per key (normally a Player): up to `burst` calls at once, refilled at `perSecond`.
-- The clock is injectable so specs stay deterministic. Callers Forget a key when its player leaves.
local RateLimit = {}
RateLimit.__index = RateLimit

type Bucket = { tokens: number, at: number }
export type RateLimit = typeof(setmetatable(
	{} :: { burst: number, perSecond: number, clock: () -> number, buckets: { [any]: Bucket } },
	RateLimit
))

function RateLimit.new(burst: number, perSecond: number, clock: (() -> number)?): RateLimit
	assert(burst >= 1 and perSecond > 0, "RateLimit: burst must be >= 1 and perSecond > 0")
	return setmetatable({ burst = burst, perSecond = perSecond, clock = clock or os.clock, buckets = {} }, RateLimit)
end

-- Spends one token for key; false when the bucket is empty.
function RateLimit.Allow(self: RateLimit, key: any): boolean
	local now = self.clock()
	local bucket = self.buckets[key]
	if not bucket then
		bucket = { tokens = self.burst, at = now }
		self.buckets[key] = bucket
	end
	bucket.tokens = math.min(self.burst, bucket.tokens + math.max(0, now - bucket.at) * self.perSecond)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function RateLimit.Forget(self: RateLimit, key: any)
	self.buckets[key] = nil
end

return RateLimit
