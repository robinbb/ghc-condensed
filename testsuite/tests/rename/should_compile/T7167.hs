{-# OPTIONS_GHC -fwarn-dodgy-imports #-}

module T7167 where

import Data.List hiding (foo)

-- an unused import is an error; the warning above is the test
_x = sort []
