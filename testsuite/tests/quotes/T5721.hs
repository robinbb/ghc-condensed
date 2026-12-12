
module T5371 where
import Language.Haskell.TH

f :: a -> Name
f (_ :: a) = ''a
