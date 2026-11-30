-- Ensure that tuple instances are brought into scope
-- See #1385

module ShouldCompile where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Eq (Eq((==)))

foo = (1,True) == (2,False)
