function compareSamples(test, pair, opening) {
    const tolerance = 0.06
    let previous = pair.a.openProgress
    let intermediate = 0
    for (let i = 0; i < 10; ++i) {
        test.wait(20)
        const reference = pair.a.openProgress
        const adapted = pair.b.openProgress
        test.verify(Math.abs(reference - adapted) <= tolerance,
                    "progress difference at sample " + i + ": " + reference + " / " + adapted)
        test.verify(opening ? reference >= previous : reference <= previous,
                    "reference progress must be monotonic")
        if (reference > 0.02 && reference < 0.98 && reference !== previous)
            ++intermediate
        previous = reference
    }
    test.verify(intermediate >= 2, "sample actual movement, not just the endpoint")
}
