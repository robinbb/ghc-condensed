
module Spec.TypeDataDecl.TypeDataDecl where

import Data.Int (Int)

data Kind = MkKind

type Number = Int

data Root (l :: Kind) = MkRecord
  { recordField :: Number
  }
