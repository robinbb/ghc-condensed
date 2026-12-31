{-# LANGUAGE PatternSynonyms, RecordWildCards #-}
module T11283 where
import Prelude
data P = MkP Bool
pattern S{x} = MkP x
d = S{x = True}
e = S{..}
f S{x=x} = x
f _ = error "f: unexpected argument"
