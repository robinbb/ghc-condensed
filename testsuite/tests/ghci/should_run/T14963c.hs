{-# OPTIONS_GHC -fdefer-type-errors #-}

import Data.Bool (Bool(True))
import Control.Monad (Monad(return))
import System.IO (IO)
test :: IO Bool
test = return True
