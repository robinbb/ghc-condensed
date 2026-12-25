{-# OPTIONS_GHC -Wall #-}
{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE ViewPatterns #-}
module T14422 where
import Data.Bool (Bool(True))
class C f where
  foo :: f a -> Bool

pattern P :: C f' => f' a
pattern P <- (foo -> True)

{-# COMPLETE P #-}

f :: C f' => f' a -> ()
f P = () -- A complete match

-- But we also have to be able to constrain applicability of a COMPLETE sig.
-- Hence another example:

class D f where
  bar :: f a -> Bool

pattern Q :: D f' => f' a
pattern Q <- (bar -> True)

instance D [] where
  bar _ = True
{-# COMPLETE Q :: [] #-}

g :: D f' => f' a -> ()
g Q = () -- Should warn! The sig shouldn't apply in a polymorphic context.

h :: [a] -> ()
h Q = () -- A complete match

-- What currently isn't possible (although, yet):
class D f => E f where
  -- Law: every match on 'Q' is COMPLETE

-- Commented out, because it's invalid syntax ATM.
-- {-# COMPLETE Q :: E f => f a #-}

i :: E f' => f' a -> ()
i Q = () -- Would be a complete match with GHC proposal #400

