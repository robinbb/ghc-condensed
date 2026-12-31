
module T9858b where
import Prelude
import Data.Typeable

test = typeRep (Proxy :: Proxy (Eq Int => Int))



