module GHC.CmmToAsm.Types
   ( NatCmmDecl
   , NatBasicBlock
   , GenBasicBlock(..)
   , blockId
   , ListGraph(..)
   , RawCmmStatics
   , RawCmmDecl
   )
where

import GHC.Cmm.Dataflow.Label
import GHC.Cmm


type NatCmmDecl statics instr
        = GenCmmDecl
                statics
                (LabelMap RawCmmStatics)
                (ListGraph instr)

type NatBasicBlock instr
        = GenBasicBlock instr
