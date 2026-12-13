import Prelude (Show, error, IO())

_head :: [a] -> a
_head (_x:_xs) = _
_head _ = error "Empty list!"

_mshow :: Show a => a -> a
_mshow _a = _

main :: IO ()
main = error "no main"
