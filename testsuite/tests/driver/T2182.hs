module T2182 where
import Prelude
instance Read (IO a) where
 readsPrec = undefined
x = read "" :: IO Bool
y = show (\v -> v)
z = (\v -> v) == (\w -> w)
