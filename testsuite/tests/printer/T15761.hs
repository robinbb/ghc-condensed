{-# LANGUAGE TypeFamilies, TypeOperators #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
data family (a + b) c d

data instance (Int + Bool) Double = Float
