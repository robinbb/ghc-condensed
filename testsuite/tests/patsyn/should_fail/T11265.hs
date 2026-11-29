{-# LANGUAGE PatternSynonyms #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
pattern A = True

class    F a
instance F A
