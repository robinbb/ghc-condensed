test('extendedliterals01', normal, compile, [''])
test('extendedliterals02', normal, compile_fail, [''])
test('extendedliterals03', [extra_ways(['ghci']), js_skip], compile_and_run, [''])
