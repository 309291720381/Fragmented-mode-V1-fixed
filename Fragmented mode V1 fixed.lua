local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local GameData = ReplicatedStorage:WaitForChild("GameData")
local LatestRoom = GameData:WaitForChild("LatestRoom")
local function ReplaceAudGit(GithubSnd, SoundName)
	local fileName = SoundName .. ".mp3"
	if writefile and getcustomasset then
		if not isfile(fileName) then
			local success, data = pcall(function()
				return game:HttpGet(GithubSnd)
			end)
			if success and data and not data:find("404: Not Found") then
				writefile(fileName, data)
			else
				warn("Failed to download audio: " .. SoundName)
				return ""
			end
		end
		return (getcustomasset or getsynasset)(fileName)
	end
	return GithubSnd
end

---====== Only let the script load at door 0 ======---
task.spawn(function()
	if LatestRoom.Value >= 1 then
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid:TakeDamage(1000)
		end

		local entityInfo = ReplicatedStorage:WaitForChild("EntityInfo")
		local deathHint = entityInfo:WaitForChild("DeathHint")
		if firesignal then
			firesignal(deathHint.OnClientEvent, { "You need to execute this script before door 1!" }, "Blue")
		end
	end
end)

task.spawn(function()
	SoundService.AmbientReverb = Enum.ReverbType.ConcertHall
	SoundService:GetPropertyChangedSignal("AmbientReverb"):Connect(function()
		if SoundService.AmbientReverb ~= Enum.ReverbType.ConcertHall then
			SoundService.AmbientReverb = Enum.ReverbType.ConcertHall
		end
	end)

	local function applyThickFog()
		Lighting.Brightness = 0.05
		Lighting.FogStart = 0
		Lighting.FogEnd = 45
		Lighting.FogColor = Color3.fromRGB(25, 20, 45)

		local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmosphere then
			atmosphere.Density = 0.85
			atmosphere.Offset = 0
			atmosphere.Color = Color3.fromRGB(25, 20, 45)
			atmosphere.Decay = Color3.fromRGB(15, 10, 30)
			atmosphere.Glare = 0
			atmosphere.Haze = 10
		end
	end

	applyThickFog()
	LatestRoom.Changed:Connect(function()
		task.wait(0.05)
		applyThickFog()
	end)

	RunService.RenderStepped:Connect(function()
		local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmosphere and atmosphere.Density < 0.8 then
			applyThickFog()
		end
	end)

	local cue2 = Instance.new("Sound")
	cue2.Name = "Spawn"
	cue2.SoundId = "rbxassetid://9113731836"
	cue2.Volume = 1
	cue2.PlaybackSpeed = 1
	cue2.Looped = true
	cue2.Parent = workspace
	cue2:Play()
end)

---====== New door sound & material changer ======---
task.spawn(function()
	local function updateRoomDoors(room)
		if not room then return end

		local mainDoorModel = room:FindFirstChild("Door")
		local mainDoor = mainDoorModel and mainDoorModel:FindFirstChild("Door")
		if mainDoor then
			mainDoor.Material = Enum.Material.Slate
			local sign = mainDoor:FindFirstChild("Sign")
			if sign then
				sign.Material = Enum.Material.Slate
			end

			if mainDoor:FindFirstChild("Open") then mainDoor.Open.SoundId = "rbxassetid://833871080" end
			if mainDoor:FindFirstChild("Unlock") then mainDoor.Unlock.SoundId = "rbxassetid://9114143616" end
			if mainDoor:FindFirstChild("SlamOpen") then
				mainDoor.SlamOpen.SoundId = "rbxassetid://4917012884"
				mainDoor.SlamOpen.TimePosition = 0.2
			end
		end

		local parts = room:FindFirstChild("Parts")
		local doorNormal = parts and parts:FindFirstChild("DoorNormal")
		local subDoor = doorNormal and doorNormal:FindFirstChild("Door")
		if subDoor then
			if subDoor:FindFirstChild("Open") then subDoor.Open.SoundId = "rbxassetid://833871080" end
			if subDoor:FindFirstChild("Unlock") then subDoor.Unlock.SoundId = "rbxassetid://9114143616" end
		end
	end

	updateRoomDoors(workspace.CurrentRooms:FindFirstChild(tostring(LatestRoom.Value)))

	LatestRoom.Changed:Connect(function(newVal)
		task.wait(0.1)
		updateRoomDoors(workspace.CurrentRooms:FindFirstChild(tostring(newVal)))
	end)
end)

---====== Achievement ======---
task.spawn(function()
	pcall(function()
		local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()
		achievementGiver({
			Title = "Deciding Your Fate",
			Desc = "You Will Regret It",
			Reason = "Execute The Fragmented Mode",
			Image = "rbxassetid://12657613720"
		})
	end)
end)

---====== Music Replacements ======---
task.spawn(function()
	pcall(function()
		local blueMusic = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainUI").Initiator.Main_Game.Health.Music.Blue
		blueMusic.SoundId = ReplaceAudGit("https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/LastGuideRmx.mp3", "LastGuideRmx")
		blueMusic.Volume = 2
	end)

	pcall(function()
		local figAmb = workspace:WaitForChild("Ambience_Figure", 10)
		if figAmb then
			figAmb.SoundId = "rbxassetid://1842842210"
			figAmb.Volume = 0.1
		end
		local figEnd = workspace:WaitForChild("Ambience_FigureEnd", 10)
		if figEnd then
			figEnd.SoundId = "rbxassetid://1088799556"
		end
	end)

	pcall(function()
		local repFloor = ReplicatedStorage:WaitForChild("ReplicatedFloor", 10)
		local seekMusic = repFloor and repFloor:FindFirstChild("SeekMusic")
		if seekMusic then
			seekMusic.SoundId = ReplaceAudGit("https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/SeekRusher.mp3", "Rusher")
		end
		local seekAmb = workspace:FindFirstChild("Ambience_Seek")
		if seekAmb then
			seekAmb.Volume = 1
		end
	end)
end)

---====== The Fragments Intro ======---
task.spawn(function()
	pcall(function()
		local p_Gui = LocalPlayer:WaitForChild("PlayerGui")
		local m_UI = p_Gui:WaitForChild("MainUI")

		LatestRoom.Changed:Wait()
		local s = m_UI:WaitForChild("MainFrame"):WaitForChild("IntroText")
		local intro = s:Clone()
		intro.Parent = m_UI
		intro.Name = "Fragment Mode Intro"
		intro.Visible = true
		intro.Text = "The Fragments"
		intro.TextTransparency = 0

		local introSnd = Instance.new("Sound")
		introSnd.Name = "FragmentedIntroAudio"
		introSnd.Volume = 3
		introSnd.Parent = workspace
		introSnd.SoundId = ReplaceAudGit("https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/FragmentedHotel.mp3", "FragmentedHotel")
		introSnd:Play()

		TweenService:Create(intro.Underline, TweenInfo.new(3), {Size = UDim2.new(1.1, 0, 0.015, 6)}):Play()
		task.wait(7)
		TweenService:Create(intro.Underline, TweenInfo.new(1.3), {Size = UDim2.new(0.95, 0, 0.015, 6)}):Play()
		task.wait(1)
		TweenService:Create(intro.Underline, TweenInfo.new(2), {ImageTransparency = 1}):Play()
		TweenService:Create(intro, TweenInfo.new(2), {TextTransparency = 1}):Play()
		TweenService:Create(intro.Underline, TweenInfo.new(7), {Size = UDim2.new(0, 0, 0.015, 6)}):Play()
		task.wait(2.3)
		intro.Visible = false
		task.wait(1)
		intro:Destroy()
	end)
end)

---====== New light flicker sounds ======---
task.spawn(function()
local replicatedStorage = game:GetService("ReplicatedStorage")
	while task.wait(0.5) do
		local bulbZap = replicatedStorage.Sounds:FindFirstChild("BulbZap")
		if bulbZap then
			bulbZap.SoundId = "rbxassetid://4398878054"
			bulbZap.Volume = 3
			bulbZap.RollOffMaxDistance = 150
		end
	end
end)
---====== Captions ======---
task.spawn(function()
local function caption(text)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption(text, true)
end
caption("Made by the Jabiss, Don't share this script on any app, link, site, or server")
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
caption("Made By The Jabiss (jabiss_).")
task.wait(3)
caption("Credits to Vynixus, Noah, ThatOneRubenGuy(Thanks you so much), and people who made the models")
end)

---====== Sprint ======---
task.spawn(function()
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Sprint%20stamina.lua?raw=true"))()
end)
---====== Wait until room is changed ======---
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()

---====== Entity attack loops ======---
task.spawn(function()
task.wait(20)
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Dread.lua?raw=true"))()
end)

task.spawn(function()
while true do
task.wait(800)
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Hungered.lua?raw=true"))()
end
end)

task.spawn(function()
while true do
task.wait(265)
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Rebound.lua?raw=true"))()
end
end)

task.spawn(function()
while true do
task.wait(370)
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Torment.lua?raw=true"))()
end
end)

task.spawn(function()
while true do
task.wait(150)
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Greed.lua?raw=true"))()
end
end)

task.spawn(function()
while true do
task.wait(772)
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Delusion%20(AKA%20old%20fallacy).lua?raw=true"))()
end
end)

task.spawn(function()
while true do
task.wait(510)
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Draft.lua?raw=true"))()
end
end)

task.spawn(function()
task.wait(107)
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Depth.lua?raw=true"))()
end)

task.spawn(function()
while true do
task.wait(540)
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Noise.lua?raw=true"))()
end
end)

task.spawn(function()
while true do
task.wait(182)
loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Struggle.lua?raw=true"))()
end
end)

task.spawn(function()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameData = ReplicatedStorage:WaitForChild("GameData")
local LatestRoom = GameData:WaitForChild("LatestRoom")
local function triggerEntity()
local entity = loadstring(game:HttpGet("https://github.com/firerygames055/Fixing-fragmented-mode-V1/blob/main/Muddle.lua?raw=true"))
if entity then
entity()
end
end
if LatestRoom.Value == 50 then
triggerEntity()
else
local connection
connection = LatestRoom.Changed:Connect(function()
if LatestRoom.Value == 50 then
connection:Disconnect()
triggerEntity()
end
end)
end
end)
