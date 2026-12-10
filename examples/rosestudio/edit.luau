-- Run against a copy with rbxlua. The save path belongs to the caller.
local rose = workspace.Fountain.Rose
local heart = rose:FindFirstChild("Heart")
assert(heart and heart:IsA("Part") and heart.Anchored, "Missing anchored rose heart")
assert(not rose:FindFirstChild("GoldenHeart"), "Already edited")

heart.Name = "GoldenHeart"
heart.Size = Vector3.new(1.5, 2, 1.5)
heart.Color = Color3.fromRGB(255, 183, 42)
print("Changed Workspace.Fountain.Rose.Heart to GoldenHeart")
