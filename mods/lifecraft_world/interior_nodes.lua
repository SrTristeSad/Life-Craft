-- Original interior furniture, with selection/collision geometry in node units.
return function(tex,wood,dark,metal,light)
    local brick=tex("#8C6B59","#6B5146",71)
    local iron=tex("#738089","#4D5960",72)
    local ember=tex("#E68C42","#FFD589",73)
    local linen=tex("#ECE2CB","#CEC5B6",74)
    local green=tex("#80A58C","#658776",75)
    local food=tex("#B99459","#CB7447",76)
    local seed=tex("#B7A36D","#809E58",77)
    local bottles=tex("#8FA9B0","#C4D5CF",78)
    local pale=tex("#BEA37C","#967B55",79)
    local function interior_palette()
        local colors={{173,126,76},{111,76,48},{145,99,78},{230,222,198},{211,171,77},{100,145,181},{109,156,119},{77,84,88},{158,170,176},{191,121,64},{243,166,63},{246,219,140}}
        local data={}
        for y=1,8 do for _,color in ipairs(colors) do for x=1,4 do data[#data+1]=string.char(color[1],color[2],color[3],255) end end end
        return "[png:"..core.encode_base64(core.encode_png(48,8,table.concat(data)))
    end
    local palette=interior_palette()
    local function prop(name,label,tiles,boxes,glow,action)
        local def={
            description=label,drawtype="mesh",mesh="lc_interior_"..name..".obj",visual_scale=0.1,tiles={palette},paramtype="light",
            selection_box={type="fixed",fixed=boxes},
            collision_box={type="fixed",fixed=boxes},
            walkable=true,diggable=false,groups={not_in_creative_inventory=1},
            light_source=glow or 0,
        }
        if action then
            def.on_rightclick=function(pos,node,p,stack)
                local L=lifecraft_life
                local q=p and p:is_player() and p:get_pos()
                if L and L[action] and q and vector.distance(q,pos)<=4 then L[action](p) end
                return stack
            end
        end
        core.register_node("lifecraft_world:"..name,def)
    end
    local function shelf()
        return {
            {-0.46,-0.5,-0.34,-0.37,0.88,0.34},
            {0.37,-0.5,-0.34,0.46,0.88,0.34},
            {-0.46,-0.45,-0.34,0.46,-0.32,0.34},
            {-0.46,0.03,-0.34,0.46,0.14,0.34},
            {-0.46,0.54,-0.34,0.46,0.67,0.34},
            {-0.46,0.82,-0.34,0.46,0.94,0.34},
            {-0.32,-0.32,-0.25,-0.04,-0.01,0.25},
            {0.06,-0.32,-0.23,0.30,-0.08,0.23},
            {-0.30,0.14,-0.24,0.04,0.48,0.24},
            {0.13,0.14,-0.19,0.31,0.40,0.19},
        }
    end
    prop("shop_shelf","Seed and goods shelf",{seed,dark,wood},shelf())
    prop("pantry_shelf","Inn pantry",{food,dark,wood},shelf())
    prop("medicine_cabinet","Medicine cabinet",{bottles,green,linen},{
        {-0.46,-0.5,-0.32,0.46,0.06,0.32},
        {-0.46,0.06,-0.32,-0.34,0.86,0.32},
        {0.34,0.06,-0.32,0.46,0.86,0.32},
        {-0.46,0.39,-0.32,0.46,0.48,0.32},
        {-0.46,0.82,-0.32,0.46,0.94,0.32},
        {-0.27,0.06,-0.21,-0.06,0.33,0.21},
        {0.05,0.06,-0.16,0.25,0.28,0.16},
        {-0.20,0.48,-0.15,0.02,0.74,0.15},
        {0.12,0.48,-0.15,0.28,0.65,0.15},
    })
    prop("supply_crate","Supply crate",{pale,dark,wood},{
        {-0.43,-0.5,-0.43,0.43,0.17,0.43},
        {-0.48,-0.43,-0.46,0.48,-0.30,0.46},
        {-0.48,0.02,-0.46,0.48,0.15,0.46},
        {-0.34,0.17,-0.34,0.34,0.25,0.34},
    })
    prop("smith_anvil","Blacksmith anvil",{iron,metal,iron},{
        {-0.34,-0.5,-0.30,0.34,-0.37,0.30},
        {-0.19,-0.37,-0.18,0.19,0.01,0.18},
        {-0.42,0.01,-0.23,0.31,0.21,0.23},
        {0.31,0.05,-0.13,0.47,0.18,0.13},
        {-0.30,0.21,-0.20,0.23,0.29,0.20},
    },0,"show_smith")
    prop("smith_forge","Blacksmith forge",{ember,brick,brick},{
        {-0.48,-0.5,-0.48,0.48,-0.05,0.48},
        {-0.48,-0.05,-0.48,-0.30,0.28,0.48},
        {0.30,-0.05,-0.48,0.48,0.28,0.48},
        {-0.30,-0.05,0.28,0.30,0.38,0.48},
        {-0.24,-0.05,-0.28,0.24,0.03,0.22},
        {-0.20,0.38,0.15,0.20,0.90,0.46},
    },13)
    prop("smith_rack","Metal tool rack",{iron,dark,metal},{
        {-0.44,-0.5,0.16,-0.33,0.78,0.35},
        {0.33,-0.5,0.16,0.44,0.78,0.35},
        {-0.44,0.57,0.13,0.44,0.73,0.37},
        {-0.30,-0.20,-0.04,-0.21,0.60,0.14},
        {-0.39,0.49,-0.16,-0.12,0.63,0.15},
        {0.12,-0.19,-0.03,0.21,0.60,0.14},
        {0.05,0.42,-0.14,0.28,0.60,0.15},
    })
    prop("clinic_cot","Examination cot",{linen,green,linen},{
        {-0.39,-0.5,-0.41,-0.26,-0.15,-0.29},
        {0.26,-0.5,-0.41,0.39,-0.15,-0.29},
        {-0.39,-0.5,0.28,-0.26,-0.15,0.41},
        {0.26,-0.5,0.28,0.39,-0.15,0.41},
        {-0.43,-0.15,-0.47,0.43,0.02,0.47},
        {-0.41,0.02,-0.45,0.41,0.15,0.45},
        {-0.30,0.15,0.17,0.30,0.24,0.42},
    })
    local function tablebase(top)
        local underside=top-0.14
        return {
            {-0.45,underside,-0.42,0.45,top,0.42},
            {-0.40,-0.5,-0.36,-0.26,underside,-0.22},
            {0.26,-0.5,-0.36,0.40,underside,-0.22},
            {-0.40,-0.5,0.22,-0.26,underside,0.36},
            {0.26,-0.5,0.22,0.40,underside,0.36},
            {-0.42,top-0.20,-0.405,0.42,underside,-0.355},
            {-0.42,top-0.20,0.355,0.42,underside,0.405},
        }
    end
    local desk=tablebase(0.45)
    desk[#desk+1]={-0.25,0.45,-0.19,0.16,0.50,0.15}
    desk[#desk+1]={0.22,0.45,0.11,0.34,0.65,0.23}
    prop("clinic_desk","Healer's examination desk",{linen,dark,wood},desk)
    prop("dining_table","Dining table",{pale,dark,wood},tablebase(0.32))
    prop("dining_chair","Chair",{wood,dark,wood},{
        {-0.31,-0.5,-0.31,-0.20,-0.13,-0.20},
        {0.20,-0.5,-0.31,0.31,-0.13,-0.20},
        {-0.31,-0.5,0.20,-0.20,0.61,0.31},
        {0.20,-0.5,0.20,0.31,0.61,0.31},
        {-0.35,-0.13,-0.35,0.35,0.01,0.35},
        {-0.32,0.46,0.20,0.32,0.63,0.32},
        {-0.21,0.01,0.24,-0.15,0.46,0.30},
        {-0.03,0.01,0.24,0.03,0.46,0.30},
        {0.15,0.01,0.24,0.21,0.46,0.30},
    })
    prop("inn_hearth","Inn cooking stove",{iron,brick,metal},{
        {-0.46,-0.5,-0.43,0.46,0.12,0.43},
        {-0.48,0.12,-0.46,0.48,0.23,0.46},
        {-0.30,0.23,-0.24,-0.02,0.33,0.04},
        {0.11,0.23,-0.18,0.36,0.43,0.11},
        {-0.32,-0.30,-0.48,0.32,-0.04,-0.43},
        {0.20,0.23,0.23,0.40,0.86,0.43},
    },10,"show_restaurant")
    local bench=tablebase(0.45)
    bench[#bench+1]={-0.43,-0.19,-0.30,0.43,-0.08,0.30}
    bench[#bench+1]={-0.35,0.45,-0.20,0.24,0.55,0.12}
    bench[#bench+1]={0.28,0.45,-0.36,0.48,0.63,0.02}
    prop("carpenter_bench","Carpenter's workbench",{pale,dark,wood},bench,0,"show_carpenter")
    prop("carpenter_rack","Carpentry tool rack",{metal,dark,wood},{
        {-0.44,-0.5,0.20,-0.32,0.86,0.34},
        {0.32,-0.5,0.20,0.44,0.86,0.34},
        {-0.44,0.48,0.16,0.44,0.69,0.36},
        {-0.26,-0.20,-0.08,-0.18,0.52,0.09},
        {-0.37,0.39,-0.20,-0.08,0.57,0.10},
        {0.09,-0.15,-0.12,0.30,0.53,0.02},
    })
    prop("lumber_stack","Stacked lumber",{pale,dark,wood},{
        {-0.48,-0.5,-0.38,0.48,-0.34,0.38},
        {-0.46,-0.31,-0.40,0.46,-0.16,0.40},
        {-0.48,-0.13,-0.32,0.48,0.02,0.32},
        {-0.39,0.05,-0.36,0.39,0.19,0.36},
    })
    prop("interior_lamp","Indoor lantern",{light,metal,dark},{
        {-0.26,-0.5,-0.26,0.26,-0.36,0.26},
        {-0.06,-0.36,-0.06,0.06,0.45,0.06},
        {-0.19,0.45,-0.19,0.19,0.57,0.19},
        {-0.14,0.57,-0.14,0.14,0.82,0.14},
        {-0.20,0.82,-0.20,0.20,0.91,0.20},
    },12)
    -- Personal furniture is fixed and decorative: only the farmhouse bed
    -- and player-owned beds can advance time.
    local bed={
        {-0.43,-0.5,-0.5,0.43,-0.30,0.46},
        {-0.42,-0.30,-0.5,0.42,-0.03,0.36},
        {-0.43,-0.30,0.36,0.43,0.42,0.46},
        {-0.31,-0.08,0.13,0.31,0.04,0.35},
    }
    prop("residence_bed_green","Resident's green bed",{tex("#638A69","#92B097",81),wood,linen},bed)
    prop("residence_bed_blue","Resident's blue bed",{tex("#5B789A","#92A6BF",82),wood,linen},bed)
    local bed_foot={
        {-0.43,-0.5,-0.46,0.43,-0.30,0.5},
        {-0.42,-0.30,-0.46,0.42,-0.03,0.5},
        {-0.43,-0.30,-0.46,0.43,0.01,-0.41},
    }
    prop("residence_bed_green_foot","Resident's green bed foot",{green,wood,linen},bed_foot)
    prop("residence_bed_blue_foot","Resident's blue bed foot",{wood,wood,linen},bed_foot)
    prop("residence_wardrobe","Resident's wardrobe",{pale,dark,wood},{
        {-0.43,-0.5,-0.35,0.43,0.87,0.35},
        {-0.47,0.87,-0.39,0.47,0.98,0.39},
        {-0.39,-0.37,-0.39,-0.02,0.77,-0.35},
        {0.02,-0.37,-0.39,0.39,0.77,-0.35},
        {-0.13,0.08,-0.43,-0.06,0.22,-0.39},
        {0.06,0.08,-0.43,0.13,0.22,-0.39},
    })
    prop("residence_bookcase","Resident's bookcase",{tex("#A9956C","#6C866F",83),dark,wood},shelf())
    prop("residence_trunk","Resident's storage trunk",{pale,dark,wood},{
        {-0.46,-0.5,-0.36,0.46,-0.08,0.36},
        {-0.47,-0.08,-0.38,0.47,0.10,0.38},
        {-0.32,-0.5,-0.39,-0.23,0.11,0.39},
        {0.23,-0.5,-0.39,0.32,0.11,0.39},
        {-0.10,-0.14,-0.42,0.10,0.02,-0.38},
    })
    local home_lamp={
        {-0.22,-0.5,-0.22,0.22,-0.37,0.22},
        {-0.055,-0.37,-0.055,0.055,0.19,0.055},
        {-0.22,0.19,-0.22,0.22,0.29,0.22},
        {-0.16,0.29,-0.16,0.16,0.55,0.16},
        {-0.23,0.55,-0.23,0.23,0.66,0.23},
    }
    prop("residence_lamp","Residential lamp (lit)",{light,metal,wood},home_lamp,11)
    prop("residence_lamp_off","Residential lamp (unlit)",{tex("#6C685B","#8A8374",84),metal,wood},home_lamp,0)
end
