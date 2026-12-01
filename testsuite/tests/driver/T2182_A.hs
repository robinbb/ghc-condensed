module T2182_A where
import Data.Bool (Bool(True))
import Data.Eq (Eq((==)))
instance Eq (a -> b) where
    _ == _ = True
