{-# OPTIONS_GHC -Werror=typed-holes #-}

import Data.Bool (Bool(False, True))
import System.IO (IO)
import Prelude (undefined)
main :: IO ()
main = undefined

data Proxy k = Proxy

test1 = _ :: Proxy '( 'True, 'False )
test2 = _ :: Proxy '( '( 'True, 'False ), 'False )
test3 = _ :: Proxy '( '[ 1 ], 'False )
