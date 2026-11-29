{-# LANGUAGE NamedDefaults #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
class C a b

instance C Int String

default C (Int)
