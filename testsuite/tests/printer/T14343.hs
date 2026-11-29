{-# OPTIONS_GHC -Werror=typed-holes #-}

import Data.Bool (Bool(True))
import System.IO (IO)
import Prelude (undefined)
main :: IO ()
main = undefined

data Proxy k = Proxy

test1 = _ :: Proxy '[ 'True ]
test2 = _ :: Proxy '[ '[ 1 ] ]
test3 = _ :: Proxy '[ '( "Symbol", 1 ) ]
