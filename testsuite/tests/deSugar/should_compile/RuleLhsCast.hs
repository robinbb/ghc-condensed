-- A RULE whose left-hand side is an application in the source but whose
-- head becomes a cast once the Coercible dictionary is optimised away:
-- the desugarer must warn that it is too complicated (code 69441), not
-- crash or silently drop the rule.

module RuleLhsCast where
import Prelude
import Data.Coerce (coerce)

newtype Age = Age Int

f :: Age -> Age
f (Age n) = Age (n + 1)
{-# NOINLINE f #-}

{-# RULES "lhs-cast" forall (x :: Int). coerce f x = x + (1 :: Int) #-}
