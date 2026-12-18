module T10897 where
import Data.Bool (Bool(True))
import T10897a
import Prelude (error)

y = case True of { Single y' -> y'; _ -> error "y: unexpected value" }
