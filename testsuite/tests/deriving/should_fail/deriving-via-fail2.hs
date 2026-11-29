{-# LANGUAGE DerivingVia #-}
{-# LANGUAGE StandaloneDeriving #-}
module DerivingViaFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a
data A = A
deriving via Maybe instance C A
