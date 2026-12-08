-- !!! ds015 -- lambdas
--
module ShouldCompile where
import Prelude (error)

f x = ( \ x -> x ) x

g x y = ( \ x y -> y x ) ( \ x -> x ) x

h x y = ( \case (x:xs) -> x
                _ -> error "h: unexpected value" ) x
