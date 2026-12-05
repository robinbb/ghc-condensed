{-# LANGUAGE UnliftedNewtypes #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnboxedTuples #-}
{-# LANGUAGE GADTs #-}

module T25611c where

import Prelude (fromInteger)

import GHC.Exts (Int#,Word#)
import GHC.Exts (TYPE,RuntimeRep(IntRep))

data family DF :: TYPE (r :: RuntimeRep)

-- it used to be failed: see #18891 and !4419
-- See Note [Kind inference for data family instances]
-- in GHC.Tc.TyCl.Instance
-- but succ now see #25611
newtype instance DF = MkDF1a Int#
newtype instance DF = MkDF2a Word#
newtype instance DF = MkDF3a (# Int#, Word# #)

go = 1
  where
    _x :: DF @IntRep
    _x = MkDF1a 3#
