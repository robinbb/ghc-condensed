{-# LANGUAGE MagicHash #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- The danger here is getting a type like
--      f :: forall (a::??). a -> Bool
-- and hence allowing the bogus calls that follow

f _ = True

h _v = f 3#
-- h v = (f 3#, f 4.3#, f True)
