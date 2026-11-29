{-# LANGUAGE NamedDefaults #-}
module T12488d ( T (default C) ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where

data T = A