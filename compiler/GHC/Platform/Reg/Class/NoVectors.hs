{-# LANGUAGE PatternSynonyms #-}

-- | Register classes for architectures which don't have any vector registers.
module GHC.Platform.Reg.Class.NoVectors
  ( RegClass ( RcInteger, RcFloat )
  , allRegClasses
  )

where

import Data.Eq ((==))
import Prelude (fromInteger)

import GHC.Platform.Reg.Class ( RegClass(..) )

pattern RcInteger, RcFloat :: RegClass
pattern RcInteger = RegClass 0
pattern RcFloat   = RegClass 1
{-# COMPLETE RcInteger, RcFloat #-}


allRegClasses :: [RegClass]
allRegClasses = [RcInteger, RcFloat]
