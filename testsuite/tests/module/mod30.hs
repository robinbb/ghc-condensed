-- !!! Imported class clashes with local class definition
module M where
import Prelude(Bool)
class Eq a where (==) :: a -> a -> Bool
