import Data.Eq ((==))
import Data.Eq (Eq)
import System.IO (putStrLn)
import Prelude (Num(fromInteger, (+), (*), abs, signum, negate))
import Prelude (error)
data D = D deriving Eq

instance Num D where
  fromInteger _ = D
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  negate = error "negate: not implemented"

main = do
    case 3 :: D of
        1 -> putStrLn "A"
