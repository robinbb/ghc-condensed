{-# LANGUAGE PatternSynonyms #-}
module WildcardInPatSynSig where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern Single :: () => (Show a) => _ -> [a]
pattern Single x = [x]
