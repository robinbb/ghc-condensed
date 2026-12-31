module T7102B where
import Prelude
import T7102A
type instance T a _ = a
from :: a -> T a b
from = id
