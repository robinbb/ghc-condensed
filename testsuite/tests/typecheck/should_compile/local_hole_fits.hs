import Prelude (Show, error, IO())

head :: [a] -> a
head (_x:_xs) = _
head _ = error "Empty list!"

mshow :: Show a => a -> a
mshow _a = _

main :: IO ()
main = error "no main"
