<script
    lang="ts"
    generics="T extends { id: number }, K extends keyof T & string"
>
    import { Input } from "#lib/components/ui/input/index.js";
    import { type ErrorContext, setField } from "#lib/client.svelte.js";
    import { getContext } from "svelte";
    import { cn } from "#lib/utils.js";

    interface Props {
        row: T;
        column: K;
        /** Saves the new value, the cell is rolled back if it rejects */
        save(patch: { id: number } & Partial<T>): Promise<unknown>;
        type?: "text" | "number";
        step?: number;
        class?: string;
        placeholder?: string;
        /** An empty cell saves null instead of being rejected */
        nullable?: boolean;
        /** Extra classes applied while the value is null */
        nullClass?: string;
    }

    const {
        row,
        column,
        save,
        nullable = false,
        type = typeof row[column] === "number" || nullable ? "number" : "text",
        step = 0.01,
        class: cssClass = type === "number" ? "w-24" : "",
        placeholder,
        nullClass = "",
    }: Props = $props();

    const errorCtx = getContext<ErrorContext>("error-context");
</script>

<Input
    {type}
    {step}
    {placeholder}
    value={(row[column] ?? "") as string | number}
    class={cn(cssClass, row[column] == null && nullClass)}
    onchange={(e) => {
        const oldValue = row[column];
        let value = (
            type === "number"
                ? e.currentTarget.valueAsNumber
                : e.currentTarget.value
        ) as T[K] | null;
        if (nullable && e.currentTarget.value === "") value = null;
        else if (type === "number" && Number.isNaN(value)) {
            e.currentTarget.value = String(oldValue ?? "");
            return;
        }
        setField(row, column, value as T[K]);
        save({ id: row.id, [column]: value } as { id: number } & Partial<T>).catch(
            () => {
                // Rollback
                setField(row, column, oldValue);
                errorCtx.message = `Erreur lors de la modification de <pre>${column}</pre>`;
            },
        );
    }}
/>
