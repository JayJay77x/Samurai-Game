-- Studio command bar, Edit mode.
local rs = game:GetService("ReplicatedStorage")
local name = "GridironProShowcase"
local module = rs:FindFirstChild(name) or Instance.new("ModuleScript")
module.Name = name
module.Source = [==[
local function K(t, e, p, ...)
	return {t=t, e=e, p=p, m={...}}
end

local stand = {R={1,-7,2,-.05,-.06}, W={2,5,-3}, N={-3,2}, LS={7,0,-16}, LE={22}, RS={11,0,16}, RE={29}, LH={6}, LK={-10}, RH={9}, RK={-15}}
local dip = {R={-24,0,0,0,-.43}, W={-9}, N={21}, LS={-27,0,-18}, LE={41}, RS={-27,0,18}, RE={41}, LH={58}, LK={-87}, RH={58}, RK={-87}}
local function griddy(side, glasses)
	local frame = {R={-8,side*10,side*5,side*.12,-.12}, W={-8,-side*18,-side*7}, N={8,side*8},
		LH={43}, LK={-27}, LA={18}, RH={-13}, RK={-41}, LS={-21,3,-21}, LE={37}, RS={65,-12,24}, RE={78}}
	if side < 0 then
		frame.LH, frame.RH, frame.LK, frame.RK, frame.LA, frame.RA = frame.RH,frame.LH,frame.RK,frame.LK,nil,frame.LA
		frame.LS, frame.LE, frame.RS, frame.RE = {65,12,-24},{78},{-21,-3,21},{37}
	end
	if glasses then
		frame.LS, frame.LE, frame.LW = {78,6,-41},{121},{6,0,24}
		frame.RS, frame.RE, frame.RW = {78,-6,41},{121},{6,0,-24}
	end
	return frame
end

return {
	ShowcaseIdle = {
		K(0,"io",stand),
		K(.42,"io",{R={2,-8,3,-.07,-.08}, W={4,7,-4}, N={-4,6}, LS={8,0,-17}, LE={25}, RS={12,0,16}, RE={32}, LH={7}, LK={-13}, RH={10}, RK={-16}}),
		K(.87,"io",{R={2,-5,0,0,-.05}, W={5,4,-1}, N={-6,13}, LS={11,0,-17}, LE={29}, RS={8,0,15}, RE={22}, LH={7}, LK={-10}, RH={8}, RK={-12}}),
		K(1.32,"io",{R={0,2,-3,.06,-.08}, W={1,-6,4}, N={-1,8}, LS={12,0,-17}, LE={31}, RS={6,0,16}, RE={20}, LH={10}, LK={-15}, RH={6}, RK={-10}}),
		K(1.78,"io",{R={0,-2,-2,.02,-.07}, W={1,-1,2}, N={-2,-4}, LS={9,0,-17}, LE={26}, RS={9,0,16}, RE={23}, LH={8}, LK={-13}, RH={7}, RK={-11}}),
		K(2.22,"io",stand),
	},
	TDFistPump = {
		K(0,"io",stand), K(.19,"i",dip),
		K(.37,"o",{R={6,-12,-4,0,1.21}, W={5,-18,-8}, N={-5,12}, LS={19,0,-31}, LE={79}, RS={164,0,16}, RE={12}, LH={39}, LK={-65}, RH={-16}, RK={-48}}),
		K(.52,"i",{R={1,-8,-2,0,1.03}, W={-4,-12}, N={-1,8}, LS={37,0,-30}, LE={82}, RS={91,0,39}, RE={98}, LH={28}, LK={-39}, RH={10}, RK={-23}}),
		K(.71,"o",{R={-17,5,0,0,-.34}, W={-9,6}, N={16}, LS={65,0,-36}, LE={83}, RS={64,0,36}, RE={99}, LH={44}, LK={-65}, RH={45}, RK={-67}},"LandImpact"),
		K(.97,"io",{R={3,7,0,0,-.07}, W={8,9}, N={-5}, LS={71,3,-79}, LE={102}, RS={72,-3,79}, RE={104}, LH={9}, LK={-15}, RH={12}, RK={-17}}),
		K(1.27,"io",{R={3,13,-2,0,-.05}, W={5,11,3}, N={-5,-13}, LS={65,5,-74}, LE={98}, RS={76,-6,83}, RE={110}, LH={5}, LK={-11}, RH={8}, RK={-14}}),
		K(1.59,"io",stand,"CancelWindow"),
	},
	TDGriddy = {
		K(0,"io",stand), K(.17,"o",griddy(1,false)), K(.34,"io",griddy(-1,false)),
		K(.51,"io",griddy(1,false)), K(.68,"io",griddy(-1,true)),
		K(.85,"io",griddy(1,true)), K(1.02,"io",griddy(-1,true)),
		K(1.19,"io",griddy(1,false)), K(1.36,"io",griddy(-1,false)),
		K(1.58,"io",stand,"CancelWindow"),
	},
	TDBackflip = {
		K(0,"io",stand), K(.19,"i",dip),
		K(.34,"o",{R={40,0,0,0,.85,.19}, W={11}, N={4}, LS={145,0,-17}, LE={25}, RS={145,0,17}, RE={25}, LH={34}, LK={-57}, RH={32}, RK={-58}}),
		K(.46,"l",{R={121,0,0,0,1.50,.34}, W={-19}, N={15}, LS={68,0,-14}, LE={73}, RS={68,0,14}, RE={73}, LH={96}, LK={-111}, RH={96}, RK={-111}}),
		K(.58,"l",{R={219,0,0,0,1.56,.47}, W={-26}, N={22}, LS={65,0,-14}, LE={78}, RS={65,0,14}, RE={78}, LH={105}, LK={-124}, RH={105}, RK={-124}}),
		K(.70,"l",{R={298,0,0,0,1.00,.56}, W={-15}, N={18}, LS={44,0,-35}, LE={57}, RS={44,0,35}, RE={57}, LH={63}, LK={-68}, RH={62}, RK={-69}}),
		K(.86,"o",{R={339,0,0,0,-.43,.54}, W={-13}, N={23}, LS={69,0,-31}, LE={43}, RS={70,0,31}, RE={43}, LH={54}, LK={-81}, RH={54}, RK={-81}},"LandImpact"),
		K(1.06,"io",{R={356,0,0,0,-.18,.42}, W={-4}, N={9}, LS={31,0,-22}, LE={40}, RS={30,0,22}, RE={40}, LH={30}, LK={-43}, RH={31}, RK={-43}}),
		K(1.34,"io",stand,"CancelWindow"),
	},
}
]==]
module.Parent = rs
