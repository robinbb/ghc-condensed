module T7102C where
import Prelude
import T7102A
type instance T _ b = b
to :: T a b -> b
to = id
