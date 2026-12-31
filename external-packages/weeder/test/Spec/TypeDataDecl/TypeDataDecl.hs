
module Spec.TypeDataDecl.TypeDataDecl where

import Prelude

data Kind = MkKind

type Number = Int

data Root (l :: Kind) = MkRecord
  { recordField :: Number
  }
