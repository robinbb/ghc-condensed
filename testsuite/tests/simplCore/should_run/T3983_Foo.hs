module T3983_Foo where

import Prelude

import Control.Monad (unless)
import T3983_Bar

foo :: Bool -> Bool -> IO ()
foo a b = unless a $ throwX (if b then "" else "")
