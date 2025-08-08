--- STEAMODDED HEADER
--- MOD_NAME: CyclingBadges
--- MOD_ID: CyclingBadges
--- MOD_AUTHOR: Kathexis
--- MOD_DESCRIPTION: Standalone mod with Cryptid-style credit badges
--- BADGE_COLOUR: 708b91
--- CONFLICTS: [Cryptid<=1.0.0]

-- Standalone implementation of Cryptid's badge system

function SMODS.create_mod_badges(obj, badges)
    -- Call the original function first
    original_create_mod_badges(obj, badges)
    
    if not SMODS.config.no_mod_badges and obj and obj.credits then
        local function calc_scale_fac(text)
            local size = 0.9
            local font = G.LANG.font
            local max_text_width = 2 - 2 * 0.05 - 4 * 0.03 * size - 2 * 0.03
            local calced_text_width = 0
            -- Math reproduced from DynaText:update_text
            for _, c in utf8.chars(text) do
                local tx = font.FONT:getWidth(c) * (0.33 * size) * G.TILESCALE * font.FONTSCALE
                    + 2.7 * 1 * G.TILESCALE * font.FONTSCALE
                calced_text_width = calced_text_width + tx / (G.TILESIZE * G.TILESCALE)
            end
            local scale_fac = calced_text_width > max_text_width and max_text_width / calced_text_width or 1
            return scale_fac
        end
        
        if obj.credits.art or obj.credits.code or obj.credits.idea then
            local scale_fac = {}
            local min_scale_fac = 1
            local strings = { "Credits" } -- Changed from "Cryptid" to "Credits"
            
            for _, v in ipairs({ "idea", "art", "code" }) do
                if obj.credits[v] then
                    for i = 1, #obj.credits[v] do
                        -- Simplified localization - just use the format directly
                        local credit_text = string.upper(v:sub(1,1)) .. v:sub(2) .. ": " .. obj.credits[v][i]
                        strings[#strings + 1] = credit_text
                    end
                end
            end
            
            for i = 1, #strings do
                scale_fac[i] = calc_scale_fac(strings[i])
                min_scale_fac = math.min(min_scale_fac, scale_fac[i])
            end
            
            local ct = {}
            for i = 1, #strings do
                ct[i] = {
                    string = strings[i],
                }
            end
            
            local credits_badge = {
                n = G.UIT.R,
                config = { align = "cm" },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = {
                            align = "cm",
                            colour = HEX("4584b6"), -- Blue color instead of G.C.CRY_EXOTIC
                            r = 0.1,
                            minw = 2 / min_scale_fac,
                            minh = 0.36,
                            emboss = 0.05,
                            padding = 0.03 * 0.9,
                        },
                        nodes = {
                            { n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
                            {
                                n = G.UIT.O,
                                config = {
                                    object = DynaText({
                                        string = ct or "ERROR",
                                        colours = { obj.credits and obj.credits.text_colour or G.C.WHITE },
                                        silent = true,
                                        float = true,
                                        shadow = true,
                                        offset_y = -0.03,
                                        spacing = 1,
                                        scale = 0.33 * 0.9,
                                    }),
                                },
                            },
                            { n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
                        },
                    },
                },
            }
            
            -- Find and replace the default badge with our custom one
            local function eq_col(x, y)
                for i = 1, 4 do
                    if x[i] ~= y[i] then
                        return false
                    end
                end
                return true
            end
            
            for i = 1, #badges do
                if badges[i].nodes and badges[i].nodes[1] and badges[i].nodes[1].config and 
                   badges[i].nodes[1].config.colour and eq_col(badges[i].nodes[1].config.colour, HEX("708b91")) then
                    if badges[i].nodes[1].nodes and badges[i].nodes[1].nodes[2] and 
                       badges[i].nodes[1].nodes[2].config and badges[i].nodes[1].nodes[2].config.object then
                        badges[i].nodes[1].nodes[2].config.object:remove()
                    end
                    badges[i] = credits_badge
                    break
                end
            end
        end
    end
end
