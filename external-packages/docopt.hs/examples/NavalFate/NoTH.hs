import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Environment (getArgs)
import System.Console.Docopt.NoTH
import NavalFate.Shared

main :: IO ()
main = do
  --args <- getArgs
  --print args

  -- ONLY for the sake of not repeating the naval fate usage
  usageStr <- readFile "NavalFate/USAGE.docopt"

  doc <- parseUsageOrExit usageStr
  args <- parseArgsOrExit doc =<< getArgs

  navalFateDispatchArgs doc args
