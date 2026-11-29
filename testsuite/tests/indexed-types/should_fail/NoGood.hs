{-# LANGUAGE TypeFamilies #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
type family F a b
type instance F a a = Int
type instance F [a] a = Bool
