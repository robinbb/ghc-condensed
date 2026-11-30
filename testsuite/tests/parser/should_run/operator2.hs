
import Prelude (fromInteger)
import Text.Show (Show(show))
import System.IO (putStrLn)
(|..) :: a -> a -> a
x |.. y = y

f = [2|..3]

main = putStrLn (show f)
