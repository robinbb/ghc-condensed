
module DodgyExports03
  ( data MkR(..)  -- data constructors never have children ('fld' belongs to 'R')
  ) where

import Prelude

data R = MkR { fld :: Int }
