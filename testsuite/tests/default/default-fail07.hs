-- | A named default doesn't combine with ExtendedDefaultRules.

{-# LANGUAGE Haskell2010, ExtendedDefaultRules, NamedDefaults #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
default Num (Int, Double, String)

main = print []
