-- The instance decl is illegal without UndecidableInstances

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Rec f = In (f (Rec f))

instance Eq (f (Rec f)) => Eq (Rec f) where
         (In x) == (In y) = x == y

