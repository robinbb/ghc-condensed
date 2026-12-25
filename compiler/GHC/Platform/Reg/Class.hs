module GHC.Platform.Reg.Class
  ( RegClass (..), unifiedClass, noVectorsClass, allRegClasses
  , RegArch(..), registerArch )
where

import GHC.Prelude

import GHC.Types.Unique
import GHC.Builtin.Uniques ( mkRegClassUnique )
import GHC.Platform.ArchOS
import GHC.Platform.Reg.Class.Unified ( UnifiedClass )
import qualified GHC.Platform.Reg.Class.Unified as Unified
import GHC.Platform.Reg.Class.NoVectors ( NoVectorsClass )
import qualified GHC.Platform.Reg.Class.NoVectors as NoVectors
import GHC.Utils.Outputable ( Outputable(ppr), text, (<+>) )
import GHC.Utils.Panic ( pprPanic )


-- | The class of a register.
--      Used in the register allocator.
--      We treat all registers in a class as being interchangeable.
--
-- Each register architecture ('RegArch') has a type of its own classes, and
-- a compilation uses the classes of its target's architecture only.
data RegClass
  = RcUnified   !UnifiedClass
  | RcNoVectors !NoVectorsClass
  deriving ( Eq, Ord, Show )

instance Uniquable RegClass where
  getUnique rc = mkRegClassUnique $ case rc of
    RcUnified   Unified.RcInteger         -> 0
    RcUnified   Unified.RcFloatOrVector   -> 1
    RcNoVectors NoVectors.RcInteger       -> 2
    RcNoVectors NoVectors.RcFloat         -> 3

instance Outputable RegClass where
  ppr rc = text (show rc)

-- | The class of a register on a 'Unified' architecture.
unifiedClass :: RegClass -> UnifiedClass
unifiedClass (RcUnified c) = c
unifiedClass rc            = pprPanic "unifiedClass" (text "not a Unified class:" <+> ppr rc)

-- | The class of a register on a 'NoVectors' architecture.
noVectorsClass :: RegClass -> NoVectorsClass
noVectorsClass (RcNoVectors c) = c
noVectorsClass rc              = pprPanic "noVectorsClass" (text "not a NoVectors class:" <+> ppr rc)

-- | The register classes of a register architecture.
allRegClasses :: RegArch -> [RegClass]
allRegClasses Unified   = [RcUnified Unified.RcInteger, RcUnified Unified.RcFloatOrVector]
allRegClasses NoVectors = [RcNoVectors NoVectors.RcInteger, RcNoVectors NoVectors.RcFloat]

-- | The register architecture of a given machine.
data RegArch
  -- | Floating-point and vector registers are unified (e.g. X86, AArch64).
  = Unified
  -- | No vector registers.
  | NoVectors
  deriving ( Eq, Ord, Show )

instance Outputable RegArch where
  ppr regArch = text (show regArch)

-- | What is the register architecture of the given architecture?
registerArch :: Arch -> RegArch
registerArch arch =
  case arch of
    ArchX86       -> Unified
    ArchX86_64    -> Unified
    ArchPPC       -> Unified
    ArchPPC_64 {} -> Unified
    ArchAArch64   -> Unified
    -- Support for vector registers not yet implemented for RISC-V and
    -- LoongArch; see the panics in their `classOfRealReg`.
    ArchRISCV64   -> NoVectors
    _             -> NoVectors
