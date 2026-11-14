-- With a fake MechanicLib: PickyLooter registers its tests and sends debug lines to the console.
local registered, logged = nil, {}
local ML = { Categories = { CORE = "core" } }
function ML:Register(name, info) registered = { name = name, info = info } end
function ML:Log(name, msg) logged[#logged + 1] = msg end
LibStub = function(lib, silent) return lib == "MechanicLib-1.0" and ML or nil end

local ns = LOGIN()
EXPECT("registered with Mechanic", registered and registered.name == ADDON_NAME)
EXPECT("tests handed over", registered and registered.info.tests == ns.tests)
local passed, total = registered.info.tests.runAll()
EXPECT("Mechanic's Run All passes", passed == total, passed .. "/" .. total)
OPEN_LOOT({ { id = 100 } })
END_LOOT()
EXPECT("debug lines reach Mechanic's console", #logged > 1, #logged)
