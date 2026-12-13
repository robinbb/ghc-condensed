-- This module tries to export a record field 'field' (defined below) and a
-- function 'field' (defined in another module), which shouldn't be allowed.
module T16745B
  ( R(field)
  , module T16745C
  ) where

import Data.Eq (Eq((==)))
import Data.Int (Int)

import T16745C

data R = R { field :: Int}

-- R's constructor stays unexported; this instance uses it (an unused name is an error here).
instance Eq R where
  R a == R b = a == b
