{-# LANGUAGE Strict #-}

import Data.Bool (Bool(True))
import Data.Function (($))
import System.IO (IO, print)
import Prelude (undefined)
main :: IO ()
main = print $ let _x = undefined in True
