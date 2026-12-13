
module T23010 ( A(..) ) where

import Data.Eq (Eq((==)))
import T23010_aux ( X )

data A = MkA { fld :: A, other :: X }
data B = MkB { fld :: B }

-- B's constructor and field stay unexported; this instance uses them (an unused name is an error here).
instance Eq B where
  MkB { fld = a } == MkB { fld = b } = a == b
