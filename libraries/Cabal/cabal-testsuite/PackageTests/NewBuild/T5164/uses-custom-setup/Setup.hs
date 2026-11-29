import Prelude  -- prelude-imports: no dump; list the names by hand
import Distribution.Simple (defaultMain)
import SetupLib (printExampleTxt)

main :: IO ()
main = do
  printExampleTxt
  defaultMain
