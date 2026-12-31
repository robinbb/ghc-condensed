
import Prelude
(|..) :: a -> a -> a
_ |.. y = y

f = [2|..3]

main = putStrLn (show f)
