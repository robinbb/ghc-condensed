import Prelude  -- prelude-imports: no dump; list the names by hand
import SetupDep (message)
import Distribution.Simple

main = putStrLn ("pkg Setup.hs: " ++ message) >> defaultMain
