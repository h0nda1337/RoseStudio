-- Read the result from disk in a new process, once per file format.
local rose = workspace.Fountain.Rose
local heart = rose:FindFirstChild("GoldenHeart")
assert(heart and heart:IsA("Part") and heart.Anchored, "Edited heart missing")
assert(not rose:FindFirstChild("Heart"), "Original heart was duplicated")
assert(heart.Size.X == 1.5 and heart.Size.Y == 2 and heart.Size.Z == 1.5, "Size lost")
local color = heart.Color
assert(math.abs(color.R * 255 - 255) < 1 and math.abs(color.G * 255 - 183) < 1
    and math.abs(color.B * 255 - 42) < 1, "Color lost")
assert(workspace.SpawnLocation:IsA("SpawnLocation"), "Spawn lost")
assert(workspace.CurrentCamera and workspace.CurrentCamera:IsA("Camera"), "Camera lost")
print("Verified the saved rose, spawn and camera")
