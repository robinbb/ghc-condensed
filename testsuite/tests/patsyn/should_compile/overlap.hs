-- Pattern synonyms
-- Generated code doesn't emit overlapping pattern warnings

{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where
import Prelude (error)

pattern P = ()

test P = ()
test _ = error "test: unexpected argument"
