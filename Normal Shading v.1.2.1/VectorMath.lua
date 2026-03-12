Vec3 = {x = 0.0, y = 0.0, z = 0.0}

function Vec3:new(x, y, z)
  local o = {}
  o.x = x or 0.0
  o.y = y or 0
  o.z = z or 0
  setmetatable(o, self)
  self.__index = self
  return o
end

--Add two vectors
function Vec3:Add(vec)
  return Vec3:new(self.x + vec.x, self.y + vec.y, self.z + vec.z)
end

-- Subtract two vectors
function Vec3:Sub(vec)
  return Vec3:new(self.x - vec.x, self.y - vec.y, self.z - vec.z)
end

-- Multiply two vectors
function Vec3:Mul(factor)
  return Vec3:new(self.x * factor, self.y * factor, self.z * factor)
end

-- Clamp a vector to a range
function Vec3:Clamp(min, max)
  return Vec3:new(math.max(min, math.min(max, self.x)), math.max(min, math.min(max, self.y)), math.max(min, math.min(max, self.z)))
end

-- Dot Product
function Dot(v1, v2)
  return v1.x * v2.x + v1.y * v2.y + v1.z * v2.z
end

Vec4 = {x = 0.0, y = 0.0, z = 0.0, w = 0.0}

function Vec4:new(x, y, z, w)
  local o = {}
  o.x = x or 0.0
  o.y = y or 0
  o.z = z or 0
  o.w = w or 0
  setmetatable(o, self)
  self.__index = self
  return o
end

-- Normalize
function Normalize(vector) 
  local length = math.sqrt(vector.x * vector.x + vector.y * vector.y + vector.z * vector.z)
  return Vec3:new(vector.x / length, vector.y / length, vector.z / length)
end
