{-# LANGUAGE NamedDefaults #-}

import Prelude (fromInteger)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)
import System.IO (print)
import Prelude (Double, Num)
default Show (Double, Int, String, ())
default Num (Double)

main = print 4
