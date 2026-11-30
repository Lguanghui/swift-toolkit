//
//  EPUBPublisherColorPolicyTests.swift
//  ReadiumNavigatorTests
//
//  Created by Guanghui Liang on 2026/10/10.
//

@testable import ReadiumNavigator
import ReadiumShared
import Testing

@MainActor
struct EPUBPublisherColorPolicyTests {
    @Test
    func supportsReflowableResourcesInFixedLayoutPublication() {
        var properties = Properties()
        properties.epubLayout = .reflowable
        let publication = Publication(manifest: Manifest(
            metadata: Metadata(title: "Mixed", layout: .fixed),
            readingOrder: [Link(href: "chapter.xhtml", mediaType: .xhtml, properties: properties)]
        ))
        let layouts = EPUBLayouts(readingOrder: publication.readingOrder, metadata: publication.metadata)
        let settings = EPUBSettings(preferences: EPUBPreferences(publisherColorPolicy: .preserve), defaults: EPUBDefaults(), metadata: publication.metadata, layouts: layouts)

        #expect(settings.isApplicable(\.publisherColorPolicy))
        #expect(settings.publisherColorPolicy == .preserve)
    }

    @Test
    func ignoresFixedResourcesInReflowablePublication() {
        var properties = Properties()
        properties.epubLayout = .fixed
        let publication = Publication(manifest: Manifest(
            metadata: Metadata(title: "Fixed resources"),
            readingOrder: [Link(href: "page.xhtml", mediaType: .xhtml, properties: properties)]
        ))
        let layouts = EPUBLayouts(readingOrder: publication.readingOrder, metadata: publication.metadata)
        let settings = EPUBSettings(preferences: EPUBPreferences(publisherColorPolicy: .preserve), defaults: EPUBDefaults(), metadata: publication.metadata, layouts: layouts)

        #expect(!settings.isApplicable(\.publisherColorPolicy))
    }

    @Test
    func usesRenderedReadingOrder() {
        let publication = Publication(manifest: Manifest(
            metadata: Metadata(title: "Bitmap fallback"),
            readingOrder: [Link(href: "page.xhtml", mediaType: .xhtml)]
        ))
        let layouts = EPUBLayouts(readingOrder: [Link(href: "page.jpg", mediaType: .jpeg)], metadata: publication.metadata)
        let settings = EPUBSettings(preferences: EPUBPreferences(), defaults: EPUBDefaults(), metadata: publication.metadata, layouts: layouts)

        #expect(!settings.isApplicable(\.publisherColorPolicy))
    }
}
