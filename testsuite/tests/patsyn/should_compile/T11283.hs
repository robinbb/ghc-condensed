{-# LANGUAGE PatternSynonyms, RecordWildCards #-}
module T11283 where
import Data.Bool (Bool(True))
import Prelude (error)
data P = MkP Bool
pattern S{x} = MkP x
d = S{x = True}
e = S{..}
f S{x=x} = x
f _ = error "f: unexpected argument"
