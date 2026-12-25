-- | Register classes for architectures which don't have any vector registers.
module GHC.Platform.Reg.Class.NoVectors
  ( NoVectorsClass ( RcInteger, RcFloat )
  )

where

import GHC.Prelude

data NoVectorsClass
  = RcInteger
  | RcFloat
  deriving ( Eq, Ord, Show )
