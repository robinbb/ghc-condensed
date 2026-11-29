{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE UndecidableInstances #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- The constraint in the context of an instance declaration
-- is ambiguous, but we have UndecidableInstances on, so
-- it could conceivably be ok (we'd need overlapping instances
-- too in this case).  So we allow it.
-- See Note [The ambiguity check for type signatures] in GHC.Tc.Utils.TcMType

class Bar a
instance Bar a => Bar Bool

