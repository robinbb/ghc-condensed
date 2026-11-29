--Testing flexible and Overlapping instances
import Prelude  -- prelude-imports: no dump; list the names by hand
class C a where { f :: a -> String; f _ = 3 }
instance C Int where { f = id }
instance C [Int] where f _ = "First"
f [3::Int]
-- Should override the identical one preceding
instance C [Int] where f _ = "Second"
f [3::Int]
