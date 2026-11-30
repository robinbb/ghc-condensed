
import Control.Monad ((>>))
import System.IO (IO, print)
main :: IO ()
main = do
  -- The below strings contain the characters ['\\', '\t', '\\']
  print "\	\"
  print """\	\"""
