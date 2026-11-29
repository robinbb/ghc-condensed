import Prelude  -- prelude-imports: no dump; list the names by hand
import RemotePkg (message)

main = putStrLn $ "pkg Main.hs: " ++ message
