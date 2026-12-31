-- !!! Imported class clashes with local class definition
module M where
import Prelude
class Eq a where (==) :: a -> a -> Bool
