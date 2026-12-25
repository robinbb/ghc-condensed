-- | Register classes for architectures which don't have separate registers
-- for scalar floating-point values separate from vector registers.
module GHC.Platform.Reg.Class.Unified
  ( UnifiedClass ( RcInteger, RcFloatOrVector )
  )

where

import GHC.Prelude

data UnifiedClass
  = RcInteger
  | RcFloatOrVector
  deriving ( Eq, Ord, Show )
