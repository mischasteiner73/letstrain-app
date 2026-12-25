import { createRoot } from "react-dom/client";

// Mounts a React component into every element with the given data attribute,
// passing the JSON in that attribute as props.
export function mountReact(components, attribute = "data-react-component") {
  const roots = [];
  document.querySelectorAll(`[${attribute}]`).forEach((element) => {
    const Component = components[element.getAttribute(attribute)];
    if (!Component) return;
    const props = JSON.parse(element.dataset.props || "{}");
    const root = createRoot(element);
    root.render(<Component {...props} />);
    roots.push(root);
  });
  return roots;
}
