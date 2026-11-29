{-# LANGUAGE PatternSynonyms #-}

module T25899c_helper
  ( type T (data P, data f)
  ) where

import Data.Int (Int)

data T = MkT Int

pattern P {f} = MkT f
