module A where
import Prelude
type family F a
type instance F Int = Bool
