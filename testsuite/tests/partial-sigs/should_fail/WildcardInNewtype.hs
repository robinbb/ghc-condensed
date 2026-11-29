{-# LANGUAGE PartialTypeSignatures #-}
module WildcardInNewtype where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Currently handled by the same checks as for ADTs, but in case this
-- changes in the future, add at least one test.

newtype Foo a = Foo (Either _ a)
