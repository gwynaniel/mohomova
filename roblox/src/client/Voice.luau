-- Голос: озвучення (AudioTextToSpeech) і розпізнавання мовлення (AudioSpeechToText, англійською).
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local Voice = {}
local plr = Players.LocalPlayer
local tts: any = nil
local busyStt = false

local function makeTts()
	local t = Instance.new("AudioTextToSpeech")
	pcall(function() (t :: any).AutoLocalize = false end)
	pcall(function() (t :: any).VoiceId = "1" end)
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = SoundService
	local w = Instance.new("Wire")
	w.SourceInstance = t
	w.TargetInstance = out
	w.Parent = t
	t.Parent = SoundService
	return t
end

function Voice.say(text: string, slow: boolean?)
	task.spawn(function()
		local ok, err = pcall(function()
			if not tts then
				tts = makeTts()
			end
			tts:Pause()
			tts.Text = string.sub(text, 1, 290)
			tts.Speed = slow and 0.7 or 1
			tts:LoadAsync()
			tts:Play()
		end)
		if not ok then
			warn("Мохомова TTS:", err)
		end
	end)
end

local voiceOk: boolean? = nil
function Voice.micAvailable(): boolean
	if voiceOk == nil then
		local ok, res = pcall(function()
			return game:GetService("VoiceChatService"):IsVoiceEnabledForUserIdAsync(plr.UserId)
		end)
		voiceOk = ok and res == true
	end
	return voiceOk :: boolean
end

-- Слухає до 10 секунд. onText(усе розпізнане), onState("listening" | "idle"). Повертає функцію зупинки.
function Voice.listen(onText: (string) -> (), onState: (string) -> ()): () -> ()
	if busyStt then
		return function() end
	end
	busyStt = true
	local stt, wire, conn
	local input: any = nil
	local prevMuted = nil
	local acc = ""
	local stopped = false
	local function stop()
		if stopped then return end
		stopped = true
		task.wait(0.6)
		pcall(function()
			if conn then conn:Disconnect() end
			if stt then stt.Enabled = false; stt:Destroy() end
			if wire then wire:Destroy() end
			if input and prevMuted ~= nil then input.Muted = prevMuted end
		end)
		busyStt = false
		onState("idle")
	end
	local ok, err = pcall(function()
		input = plr:FindFirstChildOfClass("AudioDeviceInput")
		if not input then
			input = Instance.new("AudioDeviceInput")
			input.Player = plr
			input.Parent = plr
		end
		prevMuted = input.Muted
		input.Muted = false
		stt = Instance.new("AudioSpeechToText")
		stt.Parent = plr
		wire = Instance.new("Wire")
		wire.SourceInstance = input
		wire.TargetInstance = stt
		wire.Parent = stt
		stt.Enabled = true
		conn = stt:GetPropertyChangedSignal("Text"):Connect(function()
			local t = stt.Text
			if t ~= "" then
				acc = (acc .. " " .. t):match("^%s*(.-)%s*$")
				stt.Text = ""
				onText(acc)
			end
		end)
	end)
	if not ok then
		warn("Мохомова STT:", err)
		busyStt = false
		onState("error")
		return function() end
	end
	onState("listening")
	task.delay(10, stop)
	return function() task.spawn(stop) end
end

return Voice
