-- !!! IOErrors should have Eq defined

import Prelude

main = print (userError "urk" == userError "urk")
