import Prelude  -- prelude-imports: no dump; list the names by hand
import Module (message)
import Distribution.Simple

main = putStrLn ("Setup.hs: " ++ message) >> defaultMain
