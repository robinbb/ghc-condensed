-- !!! IOErrors should have Eq defined

import Data.Eq (Eq((==)))
import Prelude (userError)
import System.IO

main = print (userError "urk" == userError "urk")
