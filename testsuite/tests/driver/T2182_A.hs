module T2182_A where
import Data.Bool (Bool(True))
import Data.Eq (Eq((==)))
import Text.Show.Functions
instance Eq (a -> b) where
    _ == _ = True
