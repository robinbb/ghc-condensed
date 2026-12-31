-- !!! ds015 -- lambdas
--
module ShouldCompile where
import Prelude

f x = ( \ x' -> x' ) x

g x _ = ( \ x' y -> y x' ) ( \ x'' -> x'' ) x

h x _ = ( \case (x':_) -> x'
                _ -> error "h: unexpected value" ) x
