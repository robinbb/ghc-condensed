import Prelude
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
