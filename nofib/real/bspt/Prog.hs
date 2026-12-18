module Prog(prog) where


import Data.List (lines, (++))
import Data.Eq (Eq((==)))
import Data.String (String)

-- Program module - defines the program expression

import Interface (modeller)
import Init (initialiseMouse,initialiseScreen)
import Interpret (interpret)
import Input (operationsBatch)
import BSPT (buildBSPT)
import Prelude (error)



-- Main program -----------------------------

--	prog - initialises the Geometric Modeller System
--		with an initial (null) object and with
--		interpretation (lazy) of users requirements.
--	
--		Operations can be predefined in the file
--		Input.hs, with the modeller being supplied
--		batchOperations (as opposed to operations)
--		as the second argument.

prog ::  String -> String
prog rawinp =
  initialise ++ modeller (buildBSPT []) operations
 where  
  initialise = initialiseMouse ++ initialiseScreen
  (lined, head) = case lines rawinp of { lined'@(head':_) -> (lined', head'); _ -> error "lined: unexpected value" }
  operations =
    if (head=="batch") then operationsBatch else interpret lined
