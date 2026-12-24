import Control.Monad ((>>))
import Data.List (map)
import Data.Tuple (snd)
import Data.Function ((.))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (error)
import GHC.Exts (withDict)
import GHC.Stack

foo :: HasCallStack => [Int]
foo = map (srcLocStartLine . snd) (getCallStack callStack)

bar1 :: [Int]
bar1 = foo

bar2 :: [Int]
bar2 = withDict @HasCallStack (freezeCallStack callStack) foo

main :: IO ()
main = do
  print bar1
  print bar2
  withFrozenCallStack (error "look ma, no stack!")
