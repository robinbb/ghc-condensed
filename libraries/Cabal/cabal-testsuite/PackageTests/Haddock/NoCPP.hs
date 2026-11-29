module NoCPP (Haystack) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- | For hiding needles.
data Haystack = Haystack

-- | Causes a build failure if the CPP language extension is enabled.
stringGap = "Foo\
\Bar"
