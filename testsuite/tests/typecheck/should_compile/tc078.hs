{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

-- !!! instance decls with no binds
--
module ShouldFail where

import Prelude (error)
import Data.Eq (Eq((==)))
import Data.Ord (Ord(compare))
import Data.Int (Int)

data Bar a = MkBar Int a

instance Eq a => Eq (Bar a) where
  (==) = error "==: not implemented"
instance Ord a => Ord (Bar a) where
  compare = error "compare: not implemented"
