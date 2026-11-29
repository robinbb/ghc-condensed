-- This module should be able to refer to a field like `y` that
-- only one of the imported datatypes has

import System.IO (print)
import OverloadedRecFldsRun02_A

main = print (y u)
