import Prelude (fromInteger)
import Data.Bool (Bool(False))
import Prelude (Num((*)))
f i = if ?flag then i*2 else i

g i = let ?flag=False in f i
