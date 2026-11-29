-- Do nothing, we simply want to load Prelude in ghci with -Wmissing-import-lists and -Werror
import Control.Applicative (Applicative(pure))
main = pure ()
