{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}

-- | TrustworthySafe02 with a rewrite rule. Safe would drop the rule, so the
-- module is not inferred safe and Trustworthy is accepted. The rule fires,
-- which the stderr shows.
module TrustworthySafe03 (h) where

import Prelude

g :: Int -> Int
g x = x
{-# NOINLINE g #-}

{-# RULES "g/g" forall x. g (g x) = x #-}

h :: Int -> Int
h x = g (g x)
