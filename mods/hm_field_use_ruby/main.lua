-- Lets the player use Ruby's HMs in the field without teaching them
-- to a party member. The native field-move routines still own badge checks,
-- location checks, prompts and the actual field effects.
--
-- The hook only supplies an eligible party member as the visual/user
-- representative when the requested move is one of Ruby's eight HMs and
-- nobody in the party knows it. It does not change move learnsets or battle
-- move availability.

local HM_IDS = {
  [15]  = true, -- CUT
  [19]  = true, -- FLY
  [57]  = true, -- SURF
  [70]  = true, -- STRENGTH
  [148] = true, -- FLASH
  [249] = true, -- ROCK SMASH
  [127] = true, -- WATERFALL
  [291] = true, -- DIVE
}

return function(mod)
  mod.hooks:wrap("fieldmove.eligibility", function(next, moveId, ctx)
    -- Preserve the game's normal choice whenever a party member actually
    -- knows the move, and preserve vanilla behavior for non-HM field moves.
    local mon, slot = next(moveId, ctx)
    if mon ~= nil then return mon, slot end
    if not HM_IDS[moveId] then return mon, slot end

    local party = ctx and ctx.party
    if type(party) ~= "table" then return nil, 6 end

    -- The field-move engine requires a party representative for its normal
    -- presentation path. Any non-egg party member can represent the action;
    -- the game's own badge and context checks remain authoritative.
    for index = 1, #party do
      local candidate = party[index]
      if candidate and not candidate.isEgg and not candidate.egg then
        return candidate, index - 1
      end
    end

    return nil, 6
  end)
end
