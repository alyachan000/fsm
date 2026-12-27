--!strict
--[[
	StateMachine (v1.1.0)
	A lightweight, zero-dependency, strictly-typed Finite State Machine (FSM) for Luau / Roblox.

	Features:
		- Zero external dependencies (single-script drag & drop)
		- Full --!strict Luau typing & VS Code / Studio autocomplete
		- Safe transition validation to prevent invalid state bugs

	--------------------------------------------------------------------------------
	HOW TO USE
	--------------------------------------------------------------------------------
	local StateMachine = require(path.to.StateMachine)

	-- 1. Define your initial state and allowed transitions:
	--    { [CurrentState] = { AllowedNextStates... } }
	local fsm = StateMachine.new("Idle", {
		Idle = { "Walking", "Attacking" },
		Walking = { "Idle", "Attacking" },
		Attacking = { "Idle" },
		Dead = {}, -- Terminal state (cannot transition anywhere unless forceSet is used)
	})

	-- 2. Read the current state
	print(fsm:getState()) --> "Idle"

	-- 3. Safely attempt transitions
	if fsm:canTransitionTo("Walking") then
		fsm:transitionTo("Walking") --> returns true, state becomes "Walking"
	end

	-- Attempting an unlisted transition fails safely
	local success = fsm:transitionTo("Dead") --> returns false, remains "Walking"

	-- 4. Force a state (bypasses transition rules; ideal for init/respawn/reset)
	fsm:forceSet("Idle")

	--------------------------------------------------------------------------------
	API REFERENCE
	--------------------------------------------------------------------------------
	StateMachine.new(initialState: string, transitions: Transitions, debugMode: boolean?) -> StateMachine
		Creates a new StateMachine instance starting at `initialState`.

	fsm:getState() -> string
		Returns the current active state.

	fsm:canTransitionTo(nextState: string) -> boolean
		Returns true if transitioning from the current state to `nextState` is allowed.

	fsm:transitionTo(nextState: string) -> boolean
		Transitions to `nextState` if valid and returns true.
		Otherwise, leaves the state unchanged and returns false.

	fsm:forceSet(state: string) -> ()
		Immediately changes the current state to `state`, bypassing transition rules.
]]


export type Transitions = { [string]: { string } }

-- Define the class type for 100% autocomplete in VS Code
export type StateMachine = typeof(setmetatable(
	{} :: {
		currentState: string,
		transitions: Transitions,
		debugMode: boolean
	},
	{} :: StateMachineImpl
))

type StateMachineImpl = {
	__index: StateMachineImpl,
	new: (initialState: string, transitions: Transitions, debugMode: boolean?) -> StateMachine,
	getState: (self: StateMachine) -> string,
	canTransitionTo: (self: StateMachine, nextState: string) -> boolean,
	transitionTo: (self: StateMachine, nextState: string) -> boolean,
	forceSet: (self: StateMachine, state: string) -> ()
}

local StateMachine = {} :: StateMachineImpl
StateMachine.__index = StateMachine

function StateMachine.new(initialState: string, transitions: Transitions, debugMode: boolean?): StateMachine
	local self = setmetatable({}, StateMachine) :: StateMachine
	self.currentState = initialState
	self.transitions = transitions
	self.debugMode = debugMode or false

	return self
end

function StateMachine.getState(self: StateMachine): string
	return self.currentState
end

function StateMachine.canTransitionTo(self: StateMachine, nextState: string): boolean
	local allowed = self.transitions[self.currentState]
	if not allowed then
		return false
	end
	for _, state in ipairs(allowed) do
		if state == nextState then
			return true
		end
	end
	return false
end

function StateMachine.transitionTo(self: StateMachine, nextState: string): boolean
	if self:canTransitionTo(nextState) then
		local oldState = self.currentState
		self.currentState = nextState
		if self.debugMode then
			print(`[FSM] Transition: {oldState} -> {nextState}`)
		end
		return true
	end
	return false
end

-- Used for game restart / init
function StateMachine.forceSet(self: StateMachine, state: string)
	self.currentState = state
	if self.debugMode then
		print(`[FSM] Reset to: {state}`)
	end
end

return StateMachine