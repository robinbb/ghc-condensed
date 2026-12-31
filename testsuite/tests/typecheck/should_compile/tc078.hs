{-# OPTIONS_GHC -Wno-redundant-constraints #-}

-- !!! instance decls with no binds
--
module ShouldFail where

import Prelude

data Bar a = MkBar Int a

instance Eq a => Eq (Bar a) where
  (==) = error "==: not implemented"
instance Ord a => Ord (Bar a) where
  compare = error "compare: not implemented"
