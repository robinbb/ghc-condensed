module ShouldFail where

import Prelude hiding ((**))  -- prelude-imports: no dump; list the names by hand; ** is local below

-- !!! Section precedences

-- the following is an illegal section: ** has a higher precedence than the
-- 6 that Haskell 2010 gives the prefix '-', so it needs parentheses,
-- although the literal is one token:

k = (-3 **)
  where
        (**) = const
        infixl 7 **
