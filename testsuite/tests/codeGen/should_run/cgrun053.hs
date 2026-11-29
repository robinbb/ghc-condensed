-- should run successfully and exit, i.e. without evaluating the
-- argument to return.
import Control.Monad (Monad(return))
import Prelude (undefined)
main = return undefined
