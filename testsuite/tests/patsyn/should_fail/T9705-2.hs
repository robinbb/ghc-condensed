{-# LANGUAGE PatternSynonyms #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
class C a where
    method :: a

instance C Int where
    pattern P = ()
