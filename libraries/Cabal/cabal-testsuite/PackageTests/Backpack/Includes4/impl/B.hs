module B where
import Prelude  -- prelude-imports: no dump; list the names by hand
import {-# SOURCE #-} A
data B = B A
    deriving (Show)
