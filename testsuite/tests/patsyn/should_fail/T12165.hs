{-# LANGUAGE PatternSynonyms #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P :: a -> b -> Maybe (a,b)
pattern P :: foo => bar => blah -> urgh
pattern P x y = Just (x, y)
