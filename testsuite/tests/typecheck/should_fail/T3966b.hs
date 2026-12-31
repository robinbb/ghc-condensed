
module T3966b where

import Prelude

data T = MkT {-# UNPACK #-} !(Int -> Bool)

data G where
  MkG :: {-# UNPACK #-} !G -> G

type family F a where {}
data R a = MkR { fld :: {-# UNPACK #-} !(F a) }
